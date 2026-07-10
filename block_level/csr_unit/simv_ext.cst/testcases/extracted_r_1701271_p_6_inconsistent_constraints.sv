class c_1701271_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701271_6;
    c_1701271_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00100z0110xzzx0z11z10z0xzz000010zzxxxzxzzzzzzxxxxzzxzzzxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
