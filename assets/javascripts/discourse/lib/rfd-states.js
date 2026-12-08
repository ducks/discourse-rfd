import { i18n } from "discourse-i18n";

export const RFD_STATES = [
  "ideation",
  "discussion",
  "published",
  "committed",
  "abandoned",
];

export function rfdStateOptions() {
  return RFD_STATES.map((id) => ({
    id,
    name: i18n(`discourse_rfd.states.${id}`),
  }));
}
