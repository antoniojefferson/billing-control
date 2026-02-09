RSpec.describe PaymentMethods::Registry do
  before do
    stub_const("PaymentMethods::Fake1", Class.new(PaymentMethods::Base) {
      def self.key; 'fake1'; end
      def self.label; 'Fake 1'; end
      def self.enabled?; true; end
    })
    stub_const("PaymentMethods::Fake2", Class.new(PaymentMethods::Base) {
      def self.key; 'fake2'; end
      def self.label; 'Fake 2'; end
      def self.enabled?; false; end
    })
    allow(PaymentMethods::Base).to receive(:descendants).and_return([ PaymentMethods::Fake1, PaymentMethods::Fake2 ])
  end

  it 'returns only enabled classes' do
    expect(PaymentMethods::Registry.all).to eq([ PaymentMethods::Fake1 ])
  end

  it 'finds a class by key' do
    expect(PaymentMethods::Registry.find('fake1')).to eq(PaymentMethods::Fake1)
  end

  it 'raises error if not found' do
    expect { PaymentMethods::Registry.find('unknown') }.to raise_error("Payment method 'unknown' not found")
  end
end
