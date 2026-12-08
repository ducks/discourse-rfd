# frozen_string_literal: true

RSpec.describe DiscourseRfd::Supersede do
  describe described_class::Contract, type: :model do
    it { is_expected.to validate_presence_of(:topic_id) }
    it { is_expected.to validate_presence_of(:superseded_by_number) }
  end

  describe ".call" do
    subject(:result) { described_class.call(params:, **dependencies) }

    fab!(:rfd) { Fabricate(:discourse_rfd_rfd, state: :published) }
    fab!(:replacement, :discourse_rfd_rfd)

    let(:acting_user) { rfd.topic.user }
    let(:params) { { topic_id: rfd.topic_id, superseded_by_number: replacement.number } }
    let(:dependencies) { { guardian: acting_user.guardian } }

    before { enable_current_plugin }

    context "when the replacement does not exist" do
      let(:params) { { topic_id: rfd.topic_id, superseded_by_number: 9999 } }

      it { is_expected.to fail_to_find_a_model(:replacement) }
    end

    context "when the user is not the author or staff" do
      let(:acting_user) { Fabricate(:user) }

      it { is_expected.to fail_a_policy(:can_supersede) }
    end

    context "when the user can't see the replacement" do
      before do
        replacement.topic.update!(category: Fabricate(:private_category, group: Fabricate(:group)))
      end

      it { is_expected.to fail_a_policy(:can_see_replacement) }
    end

    context "when the RFD would supersede itself" do
      let(:params) { { topic_id: rfd.topic_id, superseded_by_number: rfd.number } }

      it { is_expected.to fail_a_policy(:not_self) }
    end

    context "when everything is valid" do
      it { is_expected.to run_successfully }

      it "links the replacement and abandons the RFD" do
        result
        expect(rfd.reload).to have_attributes(superseded_by: replacement, state: "abandoned")
      end

      it "records the change with a link to the replacement" do
        result
        post = rfd.topic.posts.last
        expect(post.action_code).to eq("rfd_superseded")
        expect(post.custom_fields["action_code_path"]).to eq(replacement.topic.relative_url)
      end
    end

    context "when the RFD is committed" do
      before { rfd.update!(state: :committed) }

      it "keeps it committed" do
        result
        expect(rfd.reload).to have_attributes(superseded_by: replacement, state: "committed")
      end
    end
  end
end
