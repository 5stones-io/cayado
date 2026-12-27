require "rails_helper"

RSpec.describe AuthEmail do
  let(:logged) { [] }

  before do
    allow(Rails.logger).to receive(:warn) { |msg| logged << msg.to_s }
    allow(Resend::Emails).to receive(:send).and_return({ id: "re_123" })
  end

  describe ".password_code" do
    let(:args) { { email: "pastor@example.com", code: "482913", link: "https://x.test/set-password?email=pastor%40example.com&code=482913" } }

    context "in production" do
      before { allow(Rails.env).to receive(:production?).and_return(true) }

      it "emails the code and keeps it out of the log" do
        described_class.password_code(**args)

        expect(Resend::Emails).to have_received(:send).with(hash_including(to: ["pastor@example.com"]))
        expect(logged.join("\n")).not_to include("482913")
      end
    end

    context "outside production" do
      it "logs the code and link instead of emailing" do
        described_class.password_code(**args)

        expect(Resend::Emails).not_to have_received(:send)
        expect(logged.join("\n")).to include("482913", args[:link])
      end
    end
  end

  describe ".two_step_reset" do
    it "keeps who was reset out of the production log" do
      allow(Rails.env).to receive(:production?).and_return(true)

      described_class.two_step_reset(email: "pastor@example.com", church_name: "Grace", by_name: "Ann")

      expect(Resend::Emails).to have_received(:send)
      expect(logged.join("\n")).not_to include("pastor@example.com")
    end
  end
end
