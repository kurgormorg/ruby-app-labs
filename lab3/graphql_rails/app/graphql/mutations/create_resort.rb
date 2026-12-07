module Mutations
  class CreateResort < GraphQL::Schema::Mutation
    argument :name, String, required: true
    argument :email, String, required: true
    type Types::ResortType

    def resolve(name:, email:)
      Resort.create!(name: name, email: email)
    end
  end
end
