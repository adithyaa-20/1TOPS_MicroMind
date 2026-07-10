class c_1704010_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704010_6;
    c_1704010_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001011zxzx1z0zzz101zzz1z11xxxxzxxzxxxxzzxzzxzxzzzxzxzxzzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
