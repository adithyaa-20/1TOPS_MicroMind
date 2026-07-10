class c_1700734_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700734_6;
    c_1700734_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzxzx1x1x0011001x0z10x1zzxz1zzzzzzzxzzzzzzxzzxzxxzxzxxxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
