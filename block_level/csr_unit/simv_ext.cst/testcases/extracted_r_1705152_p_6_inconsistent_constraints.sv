class c_1705152_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705152_6;
    c_1705152_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxzzxz1z11x110zxxxx110x1000xz1zzzxxzzzzxzzzxzzzxzxxxxxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
