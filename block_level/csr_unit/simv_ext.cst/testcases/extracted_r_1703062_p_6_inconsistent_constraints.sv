class c_1703062_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703062_6;
    c_1703062_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1111z00x1xxx0xzxzzx01zzzz1z101xzxxzxzxxxzxxzzzxzxxxzxzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
