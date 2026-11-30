"Every notation element of MKErdVisual: weak entity, identifying relationship, composite, multi-valued and derived attributes, relationship attribute."
{
	{ { 'Student'. { { 'sid'. #id }. { 'address'. #composite. { 'city'. 'street' } }. { 'phone'. #multi }. { 'age'. #derived } } }.
	  { 'Dependent'. { { 'dname'. #id }. 'age' }. #weak } }.
	{ { 'has dependent'. { 'Student'. 'Dependent' }. { '1'. 'N' }. true. { 'since' } } }.
	 }
