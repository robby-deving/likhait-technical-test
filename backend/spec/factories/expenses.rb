FactoryBot.define do
  factory :expense do
    description { "MyString" }
    amount { "9.99" }
    date { Date.today }
    association :category
  end
end
