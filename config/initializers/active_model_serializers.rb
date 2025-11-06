# frozen_string_literal: true

# ActiveModelSerializers global configuration
# See: https://github.com/rails-api/active_model_serializers
ActiveModelSerializers.config.adapter = :attributes
# Keep attribute names as-is (snake_case) to match Rails models by default.
ActiveModelSerializers.config.key_transform = :unaltered
