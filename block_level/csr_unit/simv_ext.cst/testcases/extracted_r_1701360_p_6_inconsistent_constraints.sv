class c_1701360_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701360_6;
    c_1701360_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x011xz10zzzx1x01zz1x0zzzz1110xxxzzzzxzzxzzxzzzzzzzzzxzxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
