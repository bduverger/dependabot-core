# typed: strict
# frozen_string_literal: true

require "sorbet-runtime"

module Dependabot
  module Terraform
    module Utils
      class CredentialsFinder
        extend T::Sig

        DEFAULT_REGISTRY = "registry.terraform.io"

        sig { params(credentials: T::Array[Dependabot::Credential]).void }
        def initialize(credentials)
          @credentials = credentials
        end

        sig { returns(String) }
        def base_registry
          @base_registry ||= T.let(
            begin
              registry_cred = credentials.find do |cred|
                cred["type"] == "terraform_registry" && cred["replaces-base"] == true
              end
              registry_cred ? registry_cred["host"] : DEFAULT_REGISTRY
            end,
            T.nilable(String)
          )
          T.must(@base_registry)
        end

        sig { params(registry: String).returns(T::Boolean) }
        def using_default_registry?(registry)
          registry == DEFAULT_REGISTRY
        end

        private

        sig { returns(T::Array[Dependabot::Credential]) }
        attr_reader :credentials
      end
    end
  end
end
