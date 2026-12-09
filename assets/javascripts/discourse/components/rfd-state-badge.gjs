import { concat } from "@ember/helper";
import { i18n } from "discourse-i18n";

export default <template>
  <span class="discourse-rfd-badge">
    <span class="discourse-rfd-badge__number">{{@label}}</span>
    <span
      class="discourse-rfd-badge__state discourse-rfd-badge__state--{{@state}}"
    >
      {{i18n (concat "discourse_rfd.states." @state)}}
    </span>
  </span>
</template>
