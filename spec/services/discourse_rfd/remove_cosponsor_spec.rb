# frozen_string_literal: true

RSpec.describe DiscourseRfd::RemoveCosponsor do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:rfd, :discourse_rfd_rfd)
    fab!(:cosponsor_user, :user)
    fab!(:other_user, :user)

    let(:acting_user) { cosponsor_user }
    let(:params) { { topic_id: rfd.topic_id } }
    let(:dependencies) { { guardian: acting_user.guardian } }

    before do
      enable_current_plugin
      Fabricate(:discourse_rfd_cosponsor, rfd:, user: cosponsor_user)
    end

    context "when the user is not a co-sponsor" do
      let(:acting_user) { other_user }

      it { is_expected.to fail_to_find_a_model(:cosponsor) }
    end

    context "when another user tries to remove a co-sponsor" do
      let(:acting_user) { other_user }
      let(:params) { { topic_id: rfd.topic_id, user_id: cosponsor_user.id } }

      it { is_expected.to fail_a_policy(:can_remove) }
    end

    context "when a co-sponsor withdraws" do
      it { is_expected.to run_successfully }

      it "removes them" do
        expect { result }.to change { rfd.cosponsor_users.reload.to_a }.from([cosponsor_user]).to(
          [],
        )
      end
    end

    context "when the author removes a co-sponsor" do
      let(:acting_user) { rfd.topic.user }
      let(:params) { { topic_id: rfd.topic_id, user_id: cosponsor_user.id } }

      it { is_expected.to run_successfully }
    end
  end
end
