class c_1700147_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700147_6;
    c_1700147_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00zz1zz10xz1z11zz0x1xxzx000zzzzzxzxxzzxzzxxzzzxxzxxxzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
