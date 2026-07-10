class c_1703095_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703095_6;
    c_1703095_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0x0011010xx1z0xx00001zz101x01zzxzxzzxzzxzzzzxxxzxzxxzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
