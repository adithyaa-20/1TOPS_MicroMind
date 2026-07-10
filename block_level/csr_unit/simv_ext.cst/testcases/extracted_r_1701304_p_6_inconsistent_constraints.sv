class c_1701304_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701304_6;
    c_1701304_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xxz1zx0xzzx00x0z0z1xxx11z0zzxzzxzxzxzxzzzxxxzzxzzzzxxzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
