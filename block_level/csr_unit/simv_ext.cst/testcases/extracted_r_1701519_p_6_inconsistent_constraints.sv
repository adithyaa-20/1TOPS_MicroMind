class c_1701519_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701519_6;
    c_1701519_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z0110zxz01z1xxx10z01z0xx11001zzxxxxxxzxxzzxzxzxxxzzxzxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
