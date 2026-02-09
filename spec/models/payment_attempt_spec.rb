require 'rails_helper'

RSpec.describe PaymentAttempt, type: :model do
  subject { build :payment_attempt }

  describe 'associations' do
    it { should belong_to(:invoice) }
  end

  describe '#valid?' do
    context 'when payment_attempt is valid' do
      it 'all columns required is no empty' do
        expect(subject).to be_valid
      end
    end
  end
end
