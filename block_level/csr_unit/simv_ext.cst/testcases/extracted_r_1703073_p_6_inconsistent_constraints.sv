class c_1703073_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703073_6;
    c_1703073_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzz10z1z11zzxx11010xx0xxx0z10zxzzxzzzxxzzzxxzzzxxzxxzzzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
