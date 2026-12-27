/// One profile field that an approved shop can only change through admin
/// verification. [key] is the API field name, as used in `changed_fields`.
class GatedField {
  final String key;
  final String label;

  const GatedField(this.key, this.label);
}

/// The ten verified fields, in screen order. The form and both sections of
/// the pending view read their labels from here so they always match.
const kGatedFields = [
  GatedField('name', 'Business Name'),
  GatedField('description', 'Description'),
  GatedField('email', 'Email'),
  GatedField('website', 'Website'),
  GatedField('address_line', 'Address Line 1'),
  GatedField('address_line_2', 'Address Line 2'),
  GatedField('city', 'City'),
  GatedField('state', 'State'),
  GatedField('postal_code', 'Postal Code'),
  GatedField('gst_number', 'GST Number'),
];

String gatedFieldLabel(String key) =>
    kGatedFields.firstWhere((f) => f.key == key).label;
