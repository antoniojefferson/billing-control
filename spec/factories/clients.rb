FactoryBot.define do
  factory :client do
    name { FFaker::NameBR.name }
    due_day { FFaker::Number.between(from: 1, to: 31) }
    payment_method_key { 'bank_slip' }
    payment_method_settings { { cpf_cnpj: FFaker::IdentificationBR.pretty_cpf } }
    active { true }
  end
end
