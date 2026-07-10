class c_1701590_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701590_6;
    c_1701590_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11z00z1zzzxxzxxz0x1zz10xxxzx0x1xzxzzzxxxxzxxzzxxxxzzxzxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
