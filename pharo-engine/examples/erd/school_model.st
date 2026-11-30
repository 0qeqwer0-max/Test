"The school schema of examples/tsql/corrected.sql as an ER model. Evaluates to an Array {entities. relationships} for MKErdVisual."
{
	{ { 'Student'. { { 'student_id'. #id }. 'first_name'. 'last_name'. { 'FullName'. #derived }. 'date_of_birth' } }.
	  { 'Instructor'. { { 'instructor_id'. #id }. 'first_name'. 'last_name'. { 'FullName'. #derived } } }.
	  { 'Department'. { { 'dep_id'. #id } } }.
	  { 'Course'. { { 'c_id'. #id }. 'Title'. 'CreditHours' } }.
	  { 'Result'. { { 'result_id'. #id }. 'grad' } } }.
	{ { 'works in'. { 'Instructor'. 'Department' }. { 'N'. '1' } }.
	  { 'enrollment'. { 'Student'. 'Course'. 'Result' }. { 'M'. 'N'. '1' } } } }
