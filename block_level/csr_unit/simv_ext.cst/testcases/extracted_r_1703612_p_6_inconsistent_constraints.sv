class c_1703612_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703612_6;
    c_1703612_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100xx010110z1zx11zz1xz0zzx0zzzzzxzxxzzxxxxxzxxzzxzxxzxxxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
