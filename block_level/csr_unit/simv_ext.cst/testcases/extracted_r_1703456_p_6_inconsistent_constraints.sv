class c_1703456_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703456_6;
    c_1703456_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz101z1z10x1z1zx0z1zz1000x010zzxxzzxxzxxxzzxxxzxzxxzxxxxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
