import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";

export default class RfdRoute extends DiscourseRoute {
  model() {
    return ajax("/rfd/list.json");
  }

  titleToken() {
    return i18n("discourse_rfd.title");
  }
}
