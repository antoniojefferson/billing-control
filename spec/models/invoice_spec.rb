require 'rails_helper'

RSpec.describe Invoice, type: :model do
  before do
    stub_fake_payment_strategies
  end

  subject { build :invoice }

  describe 'associations' do
    it { should belong_to(:client) }
    it { should have_many(:payment_attempts) }
  end

  describe 'validations' do
    it { should validate_presence_of(:billing_month) }
    it { is_expected.to validate_uniqueness_of(:client_id).scoped_to(:billing_month) }
  end

  describe '#valid?' do
    context 'when invoice is valid' do
      it 'all columns required is no empty' do
        expect(subject).to be_valid
      end
    end

    context 'when invoice is not valid' do
      before do
        subject.billing_month = nil
        subject.client_id = nil
      end

      it 'billing_month and client_id are nil' do
        expect(subject).not_to be_valid
      end
    end
  end
end
