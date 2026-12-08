# frozen_string_literal: true

RSpec.describe DiscourseRfd::AddCosponsor do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:rfd, :discourse_rfd_rfd)
    fab!(:user)

    let(:acting_user) { user }
    let(:params) { { topic_id: rfd.topic_id } }
    let(:dependencies) { { guardian: acting_user.guardian } }

    before { enable_current_plugin }

    context "when the topic is not an RFD" do
      let(:params) { { topic_id: Fabricate(:topic).id } }

      it { is_expected.to fail_to_find_a_model(:rfd) }
    end

    context "when the author tries to co-sponsor" do
      let(:acting_user) { rfd.topic.user }

      it { is_expected.to fail_a_policy(:can_cosponsor) }
    end

    context "when the user can't see the topic" do
      before { rfd.topic.update!(category: Fabricate(:private_category, group: Fabricate(:group))) }

      it { is_expected.to fail_a_policy(:can_cosponsor) }
    end

    context "when everything is valid" do
      it { is_expected.to run_successfully }

      it "adds the user as a co-sponsor" do
        expect { result }.to change { rfd.cosponsor_users.reload.to_a }.from([]).to([user])
      end

      it "is idempotent" do
        Fabricate(:discourse_rfd_cosponsor, rfd:, user:)
        expect { result }.not_to change { DiscourseRfd::Cosponsor.count }
      end
    end
  end
end
