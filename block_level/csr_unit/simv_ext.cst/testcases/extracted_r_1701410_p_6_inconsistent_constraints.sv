class c_1701410_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701410_6;
    c_1701410_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x00xx0z101zx0z1001z111zz0z001z0zzzzxzxxzzzzzzxzxxxzzxxxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
