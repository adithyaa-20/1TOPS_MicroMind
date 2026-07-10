class c_1703646_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703646_6;
    c_1703646_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxzxxz0111x0zxx1z0x0zz1x0xx0xzxzzxzzxzzzzzxxxxxzxxxzxzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
