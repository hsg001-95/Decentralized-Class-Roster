module MyModule::ClassRoster {
    use aptos_framework::signer;
    use aptos_framework::account;
    use std::vector;

    /// Error codes for various scenarios.
    const E_ROSTER_ALREADY_EXISTS: u64 = 1;
    const E_NOT_AUTHORIZED: u64 = 2;
    const E_STUDENT_ALREADY_ENROLLED: u64 = 3;
    const E_STUDENT_NOT_FOUND: u64 = 4;

    /// Struct representing a class roster with enrolled students.
    struct ClassRoster has key {
        students: vector<address>,  // List of enrolled student addresses
        teacher: address,           // Address of the teacher who owns the roster
    }

    /// Function to create a new class roster. This must be an entry function
    /// so a user can call it to publish the resource under their account.
    public entry fun create_roster(teacher: &signer) {
        let teacher_address = signer::address_of(teacher);
        assert!(!account::has_resource<ClassRoster>(teacher_address), E_ROSTER_ALREADY_EXISTS);

        account::move_to(
            teacher,
            ClassRoster {
                students: vector::empty<address>(),
                teacher: teacher_address,
            }
        );
    }

    /// Function to add a student to the class roster.
    public entry fun add_student(teacher: &signer, student_address: address) acquires ClassRoster {
        let teacher_address = signer::address_of(teacher);
        let roster = borrow_global_mut<ClassRoster>(teacher_address);

        // Ensure only the teacher who owns the roster can add students.
        assert!(roster.teacher == teacher_address, E_NOT_AUTHORIZED);

        // Check if student is already enrolled.
        let (is_enrolled, _) = vector::index_of(&roster.students, &student_address);
        assert!(!is_enrolled, E_STUDENT_ALREADY_ENROLLED);

        // Add the student to the roster.
        vector::push_back(&mut roster.students, student_address);
    }

    /// Function to remove a student from the class roster.
    public entry fun remove_student(teacher: &signer, student_address: address) acquires ClassRoster {
        let teacher_address = signer::address_of(teacher);
        let roster = borrow_global_mut<ClassRoster>(teacher_address);

        // Ensure only the teacher who owns the roster can remove students.
        assert!(roster.teacher == teacher_address, E_NOT_AUTHORIZED);

        // Find and remove the student.
        let (is_enrolled, index) = vector::index_of(&roster.students, &student_address);
        assert!(is_enrolled, E_STUDENT_NOT_FOUND);

        vector::remove(&mut roster.students, index);
    }

    /// View function to get the current roster size.
    public fun get_roster_size(teacher_address: address): u64 acquires ClassRoster {
        let roster = borrow_global<ClassRoster>(teacher_address);
        vector::length(&roster.students)
    }
}
