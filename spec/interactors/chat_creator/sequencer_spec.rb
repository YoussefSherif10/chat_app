require 'rails_helper'

RSpec.describe ChatCreator::Sequencer, type: :interactor do
  it 'assigns next chat number using Redis incr' do
    app = create(:application)

    expect(REDIS).to receive(:incr).with("seq:app:#{app.token}:chats").and_return(7)

    result = described_class.call(application: app)

    expect(result).to be_a_success
    expect(result.number).to eq(7)
  end
end
