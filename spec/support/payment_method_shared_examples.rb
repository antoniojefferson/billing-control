RSpec.shared_examples 'payment method strategy' do |strategy_class|
  it 'has a key' do
    expect(strategy_class.key).to be_a(String).and be_present
  end

  it 'has a label' do
    expect(strategy_class.label).to be_a(String).and be_present
  end

  it 'display form_fields as array' do
    expect(strategy_class.form_fields).to be_a(Array)
  end

  it 'responds to validate_settings!' do
    expect(strategy_class).to respond_to(:validate_settings!)
    expect { strategy_class.validate_settings!({}) }.to raise_error(RuntimeError)
  end

  it 'respond to the charge!' do
    expect { strategy_class.charge!(double('Invoice', id: 1, client_id: 1)) }
    .not_to raise_error
  end

  it 'responds to next_due_date' do
    expect(strategy_class.next_due_date(10)).to be_a(Date)
  end

  it 'responds to build_date' do
    expect(strategy_class.build_date(Date.today, 10)).to be_a(Date)
  end
end
