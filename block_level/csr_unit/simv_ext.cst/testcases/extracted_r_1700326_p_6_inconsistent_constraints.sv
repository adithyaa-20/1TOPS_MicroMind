class c_1700326_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700326_6;
    c_1700326_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01x101zz100x101z00z1x01x100zzxzzxzxzzzzzzzzxzxxzzzzxxxzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
