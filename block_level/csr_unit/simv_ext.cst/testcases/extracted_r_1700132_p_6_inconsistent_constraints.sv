class c_1700132_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700132_6;
    c_1700132_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01110xzxzzz01xzxx0z111zz0zz1z1z1zzzxzxzxxzzxxxzzxxzzzxxzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
