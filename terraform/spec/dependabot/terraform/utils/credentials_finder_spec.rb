# typed: false
# frozen_string_literal: true

require "spec_helper"
require "dependabot/terraform/utils/credentials_finder"

RSpec.describe Dependabot::Terraform::Utils::CredentialsFinder do
  describe "#base_registry" do
    subject(:base_registry) { finder.base_registry }

    let(:finder) { described_class.new(credentials) }

    context "with no replaces-base credentials" do
      let(:credentials) do
        [
          {
            "type" => "terraform_registry",
            "host" => "registry.terraform.io",
            "token" => "test_token"
          }
        ]
      end

      it { is_expected.to eq("registry.terraform.io") }
    end

    context "with replaces-base set to true" do
      let(:credentials) do
        [
          {
            "type" => "terraform_registry",
            "host" => "private-registry.io",
            "token" => "test_token",
            "replaces-base" => true
          }
        ]
      end

      it { is_expected.to eq("private-registry.io") }
    end

    context "with replaces-base set to false" do
      let(:credentials) do
        [
          {
            "type" => "terraform_registry",
            "host" => "private-registry.io",
            "token" => "test_token",
            "replaces-base" => false
          }
        ]
      end

      it { is_expected.to eq("registry.terraform.io") }
    end

    context "with multiple registries and mixed replaces-base values" do
      let(:credentials) do
        [
          {
            "type" => "terraform_registry",
            "host" => "registry-1.io",
            "token" => "test_token_1",
            "replaces-base" => false
          },
          {
            "type" => "terraform_registry",
            "host" => "registry-2.io",
            "token" => "test_token_2",
            "replaces-base" => true
          }
        ]
      end

      it { is_expected.to eq("registry-2.io") }
    end

    context "with empty credentials" do
      let(:credentials) { [] }

      it { is_expected.to eq("registry.terraform.io") }
    end
  end

  describe "#using_default_registry?" do
    subject(:using_default) { finder.using_default_registry?(registry) }

    let(:finder) { described_class.new([]) }

    context "with default registry" do
      let(:registry) { "registry.terraform.io" }

      it { is_expected.to be true }
    end

    context "with custom registry" do
      let(:registry) { "custom-registry.io" }

      it { is_expected.to be false }
    end
  end
end
