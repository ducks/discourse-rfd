import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import RfdHeader from "discourse/plugins/discourse-rfd/discourse/components/rfd-header";

function outletArgs(rfd) {
  return { model: { id: 1, rfd } };
}

function buildRfd(overrides = {}) {
  return {
    number: 12,
    label: "RFD 012",
    state: "discussion",
    cosponsors: [],
    supersedes: [],
    superseded_by: null,
    is_cosponsor: false,
    can_change_state: false,
    can_cosponsor: false,
    can_manage: false,
    ...overrides,
  };
}

module("Integration | Component | RfdHeader", function (hooks) {
  setupRenderingTest(hooks);

  test("renders nothing for a topic that is not an RFD", async function (assert) {
    const args = { model: { id: 1 } };

    await render(<template><RfdHeader @outletArgs={{args}} /></template>);

    assert
      .dom(".discourse-rfd-header")
      .doesNotExist("no header without an RFD");
  });

  test("a reader sees the label and state but no controls", async function (assert) {
    const args = outletArgs(buildRfd());

    await render(<template><RfdHeader @outletArgs={{args}} /></template>);

    assert
      .dom(".discourse-rfd-badge__number")
      .hasText("RFD 012", "shows the label");
    assert
      .dom(".discourse-rfd-badge__state")
      .hasText("Discussion", "shows the state");
    assert
      .dom(".discourse-rfd-header__state-select")
      .doesNotExist("no state control");
    assert
      .dom(".discourse-rfd-header__supersede")
      .doesNotExist("no supersede button");
    assert
      .dom(".discourse-rfd-header__no-cosponsors")
      .exists("shows the empty co-sponsor message");
  });

  test("a co-sponsor sees the state control and a withdraw button", async function (assert) {
    const args = outletArgs(
      buildRfd({
        is_cosponsor: true,
        can_change_state: true,
        can_cosponsor: true,
        cosponsors: [
          { id: 2, username: "supporter", avatar_template: "/a/{size}.png" },
        ],
      })
    );

    await render(<template><RfdHeader @outletArgs={{args}} /></template>);

    assert
      .dom(".discourse-rfd-header__state-select")
      .exists("shows the state control");
    assert
      .dom(".discourse-rfd-header__withdraw-button")
      .exists("offers to withdraw");
    assert
      .dom(".discourse-rfd-header__cosponsor-button")
      .doesNotExist("does not offer to co-sponsor again");
    assert
      .dom(".discourse-rfd-header__cosponsor")
      .includesText("supporter", "lists the co-sponsor");
  });

  test("a superseded RFD links to its replacement", async function (assert) {
    const args = outletArgs(
      buildRfd({
        state: "abandoned",
        superseded_by: {
          number: 20,
          label: "RFD 020",
          title: "A better idea",
          url: "/t/a-better-idea/20",
        },
      })
    );

    await render(<template><RfdHeader @outletArgs={{args}} /></template>);

    assert
      .dom(".discourse-rfd-header__link--superseded a")
      .hasAttribute("href", "/t/a-better-idea/20", "links to the replacement");
  });
});
