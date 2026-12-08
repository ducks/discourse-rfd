import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "discourse-rfd-model-fields",
  before: "inject-discourse-objects",

  initialize() {
    withPluginApi((api) => {
      api.addModelField("topic", "rfd");
    });
  },
};
