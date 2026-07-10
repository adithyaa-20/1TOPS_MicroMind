class c_1700909_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700909_6;
    c_1700909_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x0x00z00z01zz0x0x01zxz0x0xz0zxxzzxzzzzxzxzzzzzxzzzxxzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
