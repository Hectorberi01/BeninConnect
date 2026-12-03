using BeninConnect.Modules.Administration.Application;

namespace BeninConnect.Modules.Administration.Infrastructure;

/// <summary>Largeur et hauteur lues dans l'en-tête d'un JPEG, d'un PNG ou d'un WebP (sans décoder l'image).</summary>
public sealed class ImageSizeReader : IImageSizeReader
{
    public (int Width, int Height)? Read(ReadOnlySpan<byte> data)
    {
        // PNG : bloc IHDR
        if (data.Length >= 24 && data[0] == 0x89 && data[1] == 0x50 && data[2] == 0x4E && data[3] == 0x47)
        {
            return (BigEndian(data[16..20]), BigEndian(data[20..24]));
        }

        // WebP : VP8 (avec pertes), VP8L (sans pertes) ou VP8X (étendu)
        if (data.Length >= 30 && data[..4].SequenceEqual("RIFF"u8) && data[8..12].SequenceEqual("WEBP"u8))
        {
            var chunk = data[12..16];
            if (chunk.SequenceEqual("VP8 "u8))
            {
                return ((data[26] | (data[27] << 8)) & 0x3FFF, (data[28] | (data[29] << 8)) & 0x3FFF);
            }

            if (chunk.SequenceEqual("VP8L"u8))
            {
                var bits = data[21] | (data[22] << 8) | (data[23] << 16) | (data[24] << 24);
                return ((bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1);
            }

            if (chunk.SequenceEqual("VP8X"u8))
            {
                return (1 + (data[24] | (data[25] << 8) | (data[26] << 16)), 1 + (data[27] | (data[28] << 8) | (data[29] << 16)));
            }

            return null;
        }

        // JPEG : premier segment SOF
        if (data.Length >= 4 && data[0] == 0xFF && data[1] == 0xD8)
        {
            var i = 2;
            while (i + 9 < data.Length)
            {
                if (data[i] != 0xFF)
                {
                    i++;
                    continue;
                }

                var marker = data[i + 1];
                if (marker is 0xD8 or 0x01 || marker is >= 0xD0 and <= 0xD7 || marker == 0xFF)
                {
                    i += marker == 0xFF ? 1 : 2;
                    continue;
                }

                var length = (data[i + 2] << 8) | data[i + 3];
                if (marker is >= 0xC0 and <= 0xCF && marker is not 0xC4 and not 0xC8 and not 0xCC)
                {
                    return ((data[i + 7] << 8) | data[i + 8], (data[i + 5] << 8) | data[i + 6]);
                }

                i += 2 + length;
            }
        }

        return null;
    }

    private static int BigEndian(ReadOnlySpan<byte> b) => (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3];
}
