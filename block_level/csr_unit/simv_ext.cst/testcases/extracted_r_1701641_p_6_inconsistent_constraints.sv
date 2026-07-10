class c_1701641_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701641_6;
    c_1701641_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz00x0zzz1zx00x01xx01x1111z11zxxxxzzxxzzxzxzxzzzxxxxzzzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
