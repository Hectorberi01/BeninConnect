using Microsoft.AspNetCore.Builder;

namespace BeninConnect.Modules.Administration.Contracts;

/// <summary>Droits de la console (vérifiés par l'API, transmis à la console pour adapter les menus).</summary>
public enum Permission
{
    DashboardView,
    MembersView,
    MembersSuspend,
    ContentModerate,
    ReportsManage,
    CommunitiesManage,
    EventsManage,
    ExportsDownload,
    AdminsManage,
    AuditView,
    SystemView,
    SystemReset,
    BackupsManage,
    EditorialManage,
    JobsManage,
    ServicesManage,
    ServicesDelete, // SuperAdmin uniquement
    BackgroundJobsManage, // tâches planifiées : SuperAdmin et Developer
    AppVersionsManage, // versions de l'application et relances : SuperAdmin, Admin et Developer
    BannersManage, // bannières de l'accueil : SuperAdmin et Admin
    SupportManage // messages des membres au compte officiel : SuperAdmin, Admin et Moderator
}
