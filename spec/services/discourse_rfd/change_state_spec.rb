# frozen_string_literal: true

RSpec.describe DiscourseRfd::ChangeState do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
    it { is_expected.to validate_inclusion_of(:state).in_array(DiscourseRfd::Rfd.states.keys) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:author, :user)
    fab!(:topic) { Fabricate(:topic, user: author) }
    fab!(:rfd) { Fabricate(:discourse_rfd_rfd, topic:) }
    fab!(:cosponsor_user, :user)
    fab!(:other_user, :user)

    let(:acting_user) { author }
    let(:params) { { topic_id: topic.id, state: "discussion" } }
    let(:dependencies) { { guardian: acting_user.guardian } }

    before do
      enable_current_plugin
      Fabricate(:discourse_rfd_cosponsor, rfd:, user: cosponsor_user)
    end

    context "when contract is invalid" do
      let(:params) { { topic_id: topic.id, state: "bogus" } }

      it { is_expected.to fail_a_contract }
    end

    context "when the topic is not an RFD" do
      let(:params) { { topic_id: Fabricate(:topic).id, state: "discussion" } }

      it { is_expected.to fail_to_find_a_model(:rfd) }
    end

    context "when the user is not the author, a co-sponsor or staff" do
      let(:acting_user) { other_user }

      it { is_expected.to fail_a_policy(:can_change_state) }
    end

    context "when the state is unchanged" do
      let(:params) { { topic_id: topic.id, state: "ideation" } }

      it { is_expected.to run_successfully }

      it "does not add a small action" do
        expect { result }.not_to change { topic.posts.count }
      end
    end

    context "when the author changes the state" do
      it { is_expected.to run_successfully }

      it "updates the state" do
        expect { result }.to change { rfd.reload.state }.from("ideation").to("discussion")
      end

      it "records the change in the topic" do
        result
        expect(topic.posts.last).to have_attributes(
          post_type: Post.types[:small_action],
          action_code: "rfd_state_discussion",
          user: author,
        )
      end
    end

    context "when a co-sponsor changes the state" do
      let(:acting_user) { cosponsor_user }

      it { is_expected.to run_successfully }
    end

    context "when the RFD is abandoned and moves back to discussion" do
      before { rfd.update!(state: :abandoned) }

      it "allows the change" do
        expect { result }.to change { rfd.reload.state }.from("abandoned").to("discussion")
      end
    end

    context "when the topic is closed" do
      before { topic.update!(closed: true) }

      it "still records the change" do
        expect { result }.to change { topic.posts.count }.by(1)
      end
    end
  end
end
