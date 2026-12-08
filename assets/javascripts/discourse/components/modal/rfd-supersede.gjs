import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import Form from "discourse/components/form";
import { ajax } from "discourse/lib/ajax";
import { extractError } from "discourse/lib/ajax-error";
import DButton from "discourse/ui-kit/d-button";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";

export default class RfdSupersedeModal extends Component {
  @tracked flash = null;

  formApi;

  @action
  registerApi(api) {
    this.formApi = api;
  }

  @action
  submit() {
    this.formApi.submit();
  }

  @action
  async supersede(data) {
    const topic = this.args.model.topic;
    try {
      const result = await ajax(`/rfd/${topic.id}/supersede.json`, {
        type: "PUT",
        data: { superseded_by_number: data.number },
      });
      topic.rfd = result.rfd;
      this.args.closeModal();
    } catch (e) {
      this.flash = extractError(e);
    }
  }

  <template>
    <DModal
      class="discourse-rfd-supersede-modal"
      @closeModal={{@closeModal}}
      @flash={{this.flash}}
      @title={{i18n "discourse_rfd.supersede"}}
    >
      <:body>
        <Form
          @onRegisterApi={{this.registerApi}}
          @onSubmit={{this.supersede}}
          as |form|
        >
          <form.Field
            @format="small"
            @name="number"
            @title={{i18n "discourse_rfd.supersede_prompt"}}
            @type="input-number"
            @validation="required"
            as |field|
          >
            <field.Control min="1" />
          </form.Field>
        </Form>
      </:body>
      <:footer>
        <DButton
          class="btn-primary"
          @action={{this.submit}}
          @label="discourse_rfd.supersede_confirm"
        />
      </:footer>
    </DModal>
  </template>
}
