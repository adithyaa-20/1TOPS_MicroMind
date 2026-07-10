class c_1700825_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700825_6;
    c_1700825_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x00z1xzz0zzzzz1z010x111zxz111zxxzxxxxxxxxxxxxzzzxzxxxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
