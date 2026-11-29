{ ... }:
let
  ##########################################################################
  #
  #  hop - ⌘Space launcher (~/dev/hop), replaces Alfred
  #
  #  Type a keyword to open a bookmark, `lock`/`sleep`/`restart`/... for
  #  system commands, or a leading space to search files. The package comes
  #  from the `hop` flake input; the login agent lives in modules/system.nix.
  #  Bookmarks are re-read on every open.
  #
  ##########################################################################
  bookmarks = [
    { keyword = "agenda"; title = "Open Agenda"; url = "https://calendar.google.com/calendar/u/0/r"; }
    { keyword = "apps"; title = "MentionLab Apps"; url = "https://mentionlab.cloudflareaccess.com/#/Launcher"; }
    { keyword = "axiom"; title = "Axiom"; url = "https://app.axiom.co/mentionlab-pk6a/dashboards"; }
    { keyword = "linear"; title = "Open Linear"; url = "https://linear.app/mentionlab/team/MLENG/active"; }
    { keyword = "officient"; title = "Open Officient"; url = "https://selfservice.officient.io/login/pin"; }
    { keyword = "oll"; title = "OLL"; url = "https://www.jperm.net/algs/oll"; }
    { keyword = "org"; title = "MentionLab Org"; url = "https://github.com/MentionLab"; }
    { keyword = "pigsty"; title = "Open Pigsty"; url = "http://10.1.0.28/"; }
    { keyword = "pr"; title = "Pull Requests"; url = "https://github.com/pulls"; }
    { keyword = "profile"; title = "Open Profile"; url = "https://github.com/jp-roisin"; }
    { keyword = "qdrant"; title = "[PROD] - Qdrant"; url = "http://10.1.255.129:6333/dashboard#/collections"; }
    { keyword = "repo"; title = "Open my Repositories"; url = "https://github.com/jp-roisin?tab=repositories"; }
    { keyword = "reviews"; title = "Reviews"; url = "https://github.com/pulls/review-requested"; }
    { keyword = "roadmap"; title = "Roadmap"; url = "https://smooth-plan.lovable.app/shared/dde9bc19-9e3d-40e5-bae6-1b9ba8e56289"; }
    { keyword = "std"; title = "Gleam stdlib"; url = "https://gleam-stdlib.hexdocs.pm/"; }
    { keyword = "supernova"; title = "Open AppTweak Supernova"; url = "https://apptweak.supernova-docs.io/latest/introduction-AzIW1IMJ"; }
    { keyword = "swagger"; title = "Swagger"; url = "https://api.mentionlab.io/api/docs"; }
    { keyword = "ticket"; title = "New ML Ticket"; url = "https://linear-issues-class.mentionlab.workers.dev/"; }
    { keyword = "uptime"; title = "Uptime - BetterStack"; url = "https://uptime.betterstack.com/team/t354388/monitors"; }
    { keyword = "usage"; title = "Open Claude Usage"; url = "https://claude.ai/new#settings/usage"; }
  ];
in
{
  home.file.".config/hop/bookmarks.json" = {
    force = true; # overwrite the hand-seeded file
    text = builtins.toJSON bookmarks;
  };
}
