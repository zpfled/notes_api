require 'rails_helper'

RSpec.describe User, type: :model do

  describe '.create' do
    it 'assigns an api token to the record' do
      user = User.create!(email: "zach.pflederer@bark.us", api_token: nil)
      expect(user.api_token).to be_present
      expect(user.api_token.length).to be >= 20 # hex string length
    end
  end

  
end
