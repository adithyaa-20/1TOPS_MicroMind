class c_1703283_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703283_6;
    c_1703283_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11x1zz0zzxx1100x0x00xz01xz00x1xxxxxxxzxzzxzxxxxxxxzxxzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
