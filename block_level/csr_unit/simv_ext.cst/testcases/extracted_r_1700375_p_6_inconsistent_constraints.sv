class c_1700375_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700375_6;
    c_1700375_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z10z11010z0z1zxz0z001zz0x1101zzxzxxzxxxxzxxzzxzxzxzzzzzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
