require 'rails_helper'

RSpec.describe Client, type: :model do
  before do
    stub_fake_payment_strategies
  end

  subject { build :client }

  describe 'validations' do
    it { should validate_presence_of(:name) }
  end

  describe '#valid?' do
    context 'when client is valid' do
      it 'all columns required is no empty' do
        expect(subject).to be_valid
      end
    end

    context 'when client is not valid' do
      before do
        subject.name = nil
      end

      it 'one or more of the required columns are empty' do
        expect(subject).not_to be_valid
      end
    end
  end
end
