class c_1703817_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703817_6;
    c_1703817_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx10z0z1z0z1z00x0z0x0x1x1zxzz01zxzzzxzxxzzzzxxxxzzxzxzxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
