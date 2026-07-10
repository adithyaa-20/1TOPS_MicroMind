class c_1703433_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703433_6;
    c_1703433_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0zzz00z1zzz1zx0xz11x11z0zx0xxxxxxxxxxzxxzxxxxxzzxzxzzxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
