{
  inputs,
  lib,
  ...
}:
let
  inherit (lib.attrsets)
    attrNames
    concatMapAttrs
    filterAttrs
    genAttrs
    getAttr
    hasAttr
    mapAttrsToList
    optionalAttrs
    ;
  inherit (lib.lists)
    elemAt
    filter
    foldr
    head
    isList
    singleton
    ;
  inherit (lib.trivial)
    const
    flip
    importJSON
    warn
    ;
  inherit (lib.strings)
    concatStrings
    concatStringsSep
    hasInfix
    isString
    match
    split
    splitString
    toJSON
    ;

  # EXTENSIONS
  extensions.consent-o-matic.id = "mdjildafknihdffpkfmmpnpoiajfjnjd";
  extensions.ublock-origin =
    let
      assets = importJSON "${inputs.ublock}/assets/assets.json";

      filterLists =
        (
          assets
          |> filterAttrs (_: spec: (spec.content or null) == "filters" && (spec.group or null) != "regions")
          |> flip removeAttrs [
            "ublock-experimental"
          ]
          |> attrNames
        )
        ++ [
          "spa-1" # AdGuard Spanish/Portuguese (covers Brazil)
          "user-filters"

          "https://raw.githubusercontent.com/DandelionSprout/adfilt/refs/heads/master/BrowseWebsitesWithoutLoggingIn.txt"
          "https://raw.githubusercontent.com/DandelionSprout/adfilt/refs/heads/master/ClearURLs%20for%20uBo/clear_urls_uboified.txt"
          "https://raw.githubusercontent.com/DandelionSprout/adfilt/refs/heads/master/LegitimateURLShortener.txt"
          "https://raw.githubusercontent.com/yokoffing/filterlists/refs/heads/main/annoyance_list.txt"
          "https://raw.githubusercontent.com/yokoffing/filterlists/refs/heads/main/click2load.txt"
          "https://raw.githubusercontent.com/yokoffing/filterlists/refs/heads/main/privacy_essentials.txt"
        ];

      mkStylesheet =
        hostname: css:
        let
          normalize =
            string:
            split "[[:space:]]+" string |> filter (part: isString part && part != "") |> concatStringsSep " ";
        in
        split ''/\*([^*]|\*+[^*/])*\*+/'' css
        |> filter isString
        |> concatStrings
        |> split "([^{}]+)[{]([^{}]*)[}]"
        |> filter isList
        |> map (
          rule:
          let
            selector = normalize (head rule);

            declarations =
              elemAt rule 1
              |> splitString ";"
              |> map normalize
              |> filter (declaration: declaration != "")
              |> map (
                declaration:
                if match ".*![[:space:]]*important" declaration == null then
                  "${declaration} !important"
                else
                  declaration
              );
          in
          if declarations == singleton "display: none !important" then
            "${hostname}##${selector}"
          else
            "${hostname}##${selector}:style(${concatStringsSep "; " declarations})"
        );
    in
    {
      id = "blockjmkbacgjkknlgpkjjiijinjdanf";
      preinstalled = true;

      settings.toolbar_pin = "force_pinned";

      policy.userSettings = [
        [
          "suspendUntilListsAreLoaded"
          "true"
        ]
        [
          "userFiltersTrusted"
          "true"
        ]
      ];

      policy.toOverwrite.filterLists =
        filter (name: !(hasInfix "://" name || name == "user-filters" || hasAttr name assets)) filterLists
        |> foldr (name: warn "helium: unknown ublock filter list: ${name}") filterLists;

      policy.toOverwrite.filters = [
        # YOUTUBE SHORTS -> WATCH
        ''||youtube.com/shorts/$document,uritransform=/^https:\/\/(?:www\.|m\.)?youtube\.com\/shorts\/([^\/?#]+)/https:\/\/www.youtube.com\/watch?v=\$1/''

        # YOUTUBE EMBED UNBREAK
        "@@||youtube.com/embed/$frame"
        "@@||youtube-nocookie.com/embed/$frame"

        # OLD REDDIT
        "@@||reddit.com/media$document"
        "@@||reddit.com/mod$document"
        "@@||reddit.com/poll$document"
        "@@||reddit.com/settings$document"
        "@@||reddit.com/topics$document"
        "@@||reddit.com/community-points$document"
        "@@||reddit.com/appeal$document"
        "@@||reddit.com/appeals$document"
        "@@||reddit.com/notifications$document"
        "@@||reddit.com/message/compose/$document"
        "@@||reddit.com/mail^$document"
        "@@||reddit.com/answers^$document"
        "@@||reddit.com/r/subreddit^$document"
        ''@@/^https:\/\/\w*\.?reddit\.com\/r\/[A-Za-z0-9_]+\/s\//$document''
        ''@@/^https:\/\/\w*\.?reddit\.com\/.*[?&]new_reddit=true(?:$|[&#])/$document''

        ''||reddit.com/gallery/$document,uritransform=/^https:\/\/(?:www\.|np\.|amp\.|i\.)?reddit\.com\/gallery\/(.*)/https:\/\/old.reddit.com\/comments\/\$1/''
        ''||reddit.com^$document,uritransform=/^https:\/\/(?:www\.|np\.|amp\.|i\.)?reddit\.com\/(?!gallery\/)/https:\/\/old.reddit.com\//''

        "old.reddit.com##:is(#eu-cookie-policy, #redesign-beta-optin-btn)"
      ]
      # MAKE X ANONYMOUS
      ++ mkStylesheet "x.com" /* css */ ''
        [data-testid=tweet] .r-1mrc8m9.r-1awozwy { display: none; }
        [data-testid^="UserAvatar-Container-"] { display: none; }
        a[href$="header_photo"] + div [data-testid^="UserAvatar-Container-"] { display: block; }
        [data-testid="User-Name"] > :nth-child(1) [dir=ltr],
        [data-testid="notification"] > :nth-child(1) [dir=ltr] a { display: none; }
        [data-testid="User-Name"]::before,
        [data-testid="notification"] > :nth-child(1) span[dir=ltr]::before {
          content: "Anonymous";
          opacity: 1;
          font-weight: bold;
          font-family: "TwitterChirp";
        }
        [data-testid="User-Name"]:hover::before { text-decoration: underline; }
        [data-testid="User-Name"] > :nth-child(2) [tabindex="-1"] { display: none; }
        .r-gu64tb button > span { font-size: 0; }
        .r-136ojw6.r-1wbh5a2 button::after { font-size: inherit; content: "Anonymous"; color: inherit; }
        [id^="id__"][dir=ltr] a[dir=ltr] { font-size: 0; }
        [id^="id__"][dir=ltr] a[dir=ltr]::after { font-size: 1rem; content: "Anonymous"; color: inherit; }
      '';
    };

  # YOUTUBE
  extensions.dearrow.id = "enamippconapkdmgfgjchkhakpfinmaj";
  extensions.sponsorblock.id = "mnjggcdmjocbbbhaepdhchncahnbgone";

  # NAVIGATION
  extensions.violentmonkey = {
    id = "jinjaccalgkegednnccohejagnlnfdag";
    preferences.user_scripts_enabled = true;
  };
  extensions.vimium-c.id = "hfjbmagddngcpeloejdejnfgbamkjaeg";

  # SERVICES
  extensions.kagi.id = "cdglnehniifkbagbbombnjghhcihifij";
  extensions.bitwarden = {
    id = "nngceckbapebfimnlniiiahkandclblb";
    settings.toolbar_pin = "force_pinned";
  };

  policy = {
    # EXTENSIONS
    ExtensionInstallBlocklist = singleton "*";
    ExtensionInstallAllowlist = policy.ExtensionInstallForcelist;
    ExtensionInstallForcelist =
      extensions
      |> filterAttrs (_: extension: !(extension.preinstalled or false))
      |> mapAttrsToList (const <| getAttr "id");

    ExtensionInstallSources = singleton "https://services.helium.imput.net/*";

    ExtensionSettings =
      extensions
      |> concatMapAttrs (
        _: extension: optionalAttrs (extension ? settings) { ${extension.id} = extension.settings; }
      );

    "3rdparty".extensions =
      extensions
      |> concatMapAttrs (
        _: extension: optionalAttrs (extension ? policy) { ${extension.id} = extension.policy; }
      );

    # MISC
    DefaultBrowserSettingEnabled = false;
    DeveloperToolsAvailability = 1;
    BatterySaverModeAvailability = 0;
    RestoreOnStartup = 1;

    # BOOKMARKS
    ManagedBookmarks =
      let
        mkFolder = name: children: { inherit name children; };
        mkBookmark = name: url: { inherit name url; };
        mkScriptlet =
          name: javascript:
          mkBookmark name (
            "javascript:"
            + "{${javascript}}"
            + /* javascript */ ''
              void undefined;
            ''
          );
      in
      [
        { toplevel_name = "Tools"; }

        (mkFolder "Archive" [
          (mkFolder "Wayback" [
            (mkScriptlet "View" /* javascript */ ''
              window.open("https://web.archive.org/web/*/" + location.href);
            '')
            (mkScriptlet "Save" /* javascript */ ''
              window.open("https://web.archive.org/save/" + location.href);
            '')
          ])
          (mkFolder "Archive.is" [
            (mkScriptlet "View" /* javascript */ ''
              window.open("https://archive.ph/newest/" + location.href);
            '')
            (mkScriptlet "Save" /* javascript */ ''
              window.open("https://archive.ph/?run=1&url=" + encodeURIComponent(location.href));
            '')
          ])
        ])

        (mkFolder "Reverse Image" (
          let
            mkReverse =
              name: prefix:
              mkScriptlet name /* javascript */ ''
                document.addEventListener("click", function handler(event) {
                  let image = event.target.closest("img");
                  if (!image) return;

                  event.preventDefault();
                  event.stopPropagation();
                  document.removeEventListener("click", handler, true);

                  window.open("${prefix}" + encodeURIComponent(image.src));
                }, true);
              '';
          in
          [
            (mkReverse "Yandex" "https://yandex.com/images/search?rpt=imageview&url=")
            (mkReverse "Google Lens" "https://lens.google.com/uploadbyurl?url=")
            (mkReverse "Bing" "https://www.bing.com/images/search?view=detailv2&iss=sbi&q=imgurl:")
            (mkReverse "TinEye" "https://www.tineye.com/search?url=")
          ]
        ))

        (mkFolder "Nuke" [
          (mkScriptlet "Sticky Elements" /* javascript */ ''
            document.querySelectorAll("body *").forEach((element) => {
              let position = getComputedStyle(element).position;
              if (position === "fixed" || position === "sticky") element.parentNode.removeChild(element);
            });

            document.documentElement.style.overflow = "auto";
            document.body.style.overflow = "auto";
          '')

          (mkScriptlet "Copy Paste Restrictions" /* javascript */ ''
            ["copy", "cut", "paste", "selectstart", "contextmenu", "dragstart"].forEach((eventName) => {
              document.addEventListener(eventName, (event) => event.stopPropagation(), true);
            });

            document.querySelectorAll("*").forEach((element) => {
              element.style.userSelect = "auto";
              element.style.webkitUserSelect = "auto";
            });
          '')
        ])

        (mkFolder "Toggle" (
          let
            mkIndication = text: /* javascript */ ''
              let indication = document.body.appendChild(document.createElement("div"));
              indication.textContent = ${text};

              Object.assign(indication.style, {
                position: "fixed",
                top: "0",
                left: "0",
                zIndex: "calc(infinity)",
                padding: "8px 16px",
                borderRadius: "8px",
                colorScheme: "light dark",
                background: "Canvas",
                color: "CanvasText",
                font: "14px/1 system-ui",
                pointerEvents: "none",
              });

              indication.animate(
                [
                  { opacity: 1, offset: 0.6, easing: "cubic-bezier(0.4, 0, 0.2, 1)" },
                  { opacity: 0, offset: 1 },
                ],
                { duration: 1500, fill: "forwards" },
              )
              .finished
              .then(() => indication.remove());
            '';
          in
          [
            (mkScriptlet "Password Inputs" /* javascript */ ''
              let shown = false;
              document.querySelectorAll("input").forEach((input) => {
                if (input.type === "password") {
                  input.dataset.wasPassword = "";
                  input.type = "text";
                  shown = true;
                } else if ("wasPassword" in input.dataset) {
                  delete input.dataset.wasPassword;
                  input.type = "password";
                }
              });
              ${mkIndication /* js */ ''"Passwords " + (shown ? "shown" : "hidden")''}
            '')

            (mkScriptlet "Design Mode" /* javascript */ ''
              document.designMode = document.designMode === "on" ? "off" : "on";
              ${mkIndication /* js */ ''"Design mode " + document.designMode''}
            '')

            (mkScriptlet "Selections" /* javascript */ ''
              let enabler = (window.__forceSelection ??= Object.assign(document.createElement("style"), {
                textContent: `
                  *, *::before, *::after { user-select: text !important; }
                  [data-force-selection-before]::before { content: none !important; }
                  [data-force-selection-after]::after { content: none !important; }
                `,
                stop: (event) => event.stopPropagation(),
              }));

              if (!enabler.isConnected) {
                document.head.appendChild(enabler);
                ["copy", "cut", "paste", "selectstart", "contextmenu", "dragstart"].forEach((eventName) => {
                  document.addEventListener(eventName, enabler.stop, true);
                });

                document.querySelectorAll("*").forEach((element) => {
                  [
                    ["::before", "data-force-selection-before", "afterbegin"],
                    ["::after", "data-force-selection-after", "beforeend"],
                  ].forEach(([pseudo, attribute, position]) => {
                    let content = getComputedStyle(element, pseudo).content.match(/^"(.*)"$/s)?.[1];
                    if (content == null) return;

                    element.setAttribute(attribute, "");
                    element.insertAdjacentElement(position, Object.assign(document.createElement("span"), {
                      className: "force-selection-pseudo",
                      textContent: content,
                    }));
                  });
                });
              } else {
                enabler.remove();
                ["copy", "cut", "paste", "selectstart", "contextmenu", "dragstart"].forEach((eventName) => {
                  document.removeEventListener(eventName, enabler.stop, true);
                });
                document.querySelectorAll(".force-selection-pseudo").forEach((span) => span.remove());
                document.querySelectorAll("[data-force-selection-before], [data-force-selection-after]").forEach((element) => {
                  element.removeAttribute("data-force-selection-before");
                  element.removeAttribute("data-force-selection-after");
                });
              }
              ${mkIndication /* js */ ''"Selections " + (enabler.isConnected ? "enabled" : "disabled")''}
            '')
          ]
        ))
      ];

    # SEARCH
    DefaultSearchProviderEnabled = true;
    DefaultSearchProviderName = "Kagi";
    DefaultSearchProviderSearchURL = "https://kagi.com/search?q={searchTerms}";
    DefaultSearchProviderSuggestURL = "https://kagi.com/api/autosuggest?q={searchTerms}";
    SearchSuggestEnabled = true;
  };

  preferences = {
    helium.completed_onboarding = true;
    helium.services.user_consented = true;

    helium.browser.layout = 2; # Vertical tabs.
    helium.browser.rounded_frame = false;

    helium.browser.new_tab_next_to_active = true;

    bookmark_bar.show_on_all_tabs = true;
    bookmark_bar.show_tab_groups = false;

    download.prompt_for_download = true;
  };
in
{
  flake.modules.nixos.helium =
    { ... }:
    {
      environment.etc."chromium/policies/managed/policies.json".text = toJSON policy;
      environment.etc."helium/policies/managed/policies.json".text = toJSON policy;
    };

  flake.modules.homeManager.helium =
    {
      lib,
      pkgs,
      ...
    }:
    let
      preferencesFile = pkgs.writeText "helium-preferences.json" (toJSON preferences);
    in
    {
      home.packages = singleton inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;

      home.activation.heliumPreferences = lib.hm.dag.entryAfter [ "writeBoundary" ] /* bash */ ''
        $DRY_RUN_CMD mkdir -p "$HOME/.config/helium/Default"
        if [ ! -f "$HOME/.config/helium/Default/Preferences" ]; then
          $DRY_RUN_CMD cp "${preferencesFile}" "$HOME/.config/helium/Default/Preferences"
          $DRY_RUN_CMD chmod 600 "$HOME/.config/helium/Default/Preferences"
        else
          merged=$(${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$HOME/.config/helium/Default/Preferences" "${preferencesFile}")
          $DRY_RUN_CMD echo "$merged" > "$HOME/.config/helium/Default/Preferences"
        fi
      '';

      xdg.mimeApps.defaultApplications = flip genAttrs (const "helium.desktop") [
        "application/pdf"
        "application/rdf+xml"
        "application/rss+xml"
        "application/xhtml+xml"
        "application/xhtml_xml"
        "application/xml"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/webp"
        "text/html"
        "text/xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
    };
}
