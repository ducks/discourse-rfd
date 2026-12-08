# frozen_string_literal: true

RSpec.describe DiscourseRfd::CreateRfd do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:category)
    fab!(:other_category, :category)
    fab!(:topic) { Fabricate(:topic, category:) }

    let(:params) { { topic_id: topic.id } }
    let(:dependencies) { { guardian: topic.user.guardian } }

    before do
      enable_current_plugin
      SiteSetting.discourse_rfd_categories = category.id.to_s
    end

    context "when contract is invalid" do
      let(:params) { {} }

      it { is_expected.to fail_a_contract }
    end

    context "when topic is not found" do
      let(:params) { { topic_id: -1 } }

      it { is_expected.to fail_to_find_a_model(:topic) }
    end

    context "when topic is not in an RFD category" do
      before { topic.update!(category: other_category) }

      it { is_expected.to fail_a_policy(:in_rfd_category) }
    end

    context "when topic is already an RFD" do
      before { Fabricate(:discourse_rfd_rfd, topic:) }

      it { is_expected.to fail_a_policy(:not_already_rfd) }
    end

    context "when everything is valid" do
      it { is_expected.to run_successfully }

      it "creates an RFD in ideation with the next number" do
        Fabricate(:discourse_rfd_rfd, number: 41)

        expect(result.rfd).to have_attributes(topic:, number: 42, state: "ideation")
      end

      it "starts numbering at 1" do
        expect(result.rfd.number).to eq(1)
      end
    end
  end
end
