class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
  acts_as_paranoid
  def self.inherited(subclass) # The subclass is passed as an argument. The same rule applies to all subclasses that inherit from ApplicationRecord.
    super
    subclass.table_name = subclass.to_s.gsub(/::/, '').underscore.pluralize
  end
end
