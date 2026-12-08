import { apiInitializer } from "discourse/lib/api";
import RfdHeader from "../components/rfd-header.gjs";
import RfdListBadge from "../components/rfd-list-badge.gjs";

const STATE_ICONS = {
  rfd_state_ideation: "lightbulb",
  rfd_state_discussion: "comments",
  rfd_state_published: "file-signature",
  rfd_state_committed: "check",
  rfd_state_abandoned: "xmark",
  rfd_superseded: "right-left",
};

export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");
  if (!siteSettings.discourse_rfd_enabled) {
    return;
  }

  Object.entries(STATE_ICONS).forEach(([code, icon]) =>
    api.addPostSmallActionIcon(code, icon)
  );

  api.renderInOutlet("topic-above-posts", RfdHeader);
  api.renderInOutlet("topic-list-before-status", RfdListBadge);
});
