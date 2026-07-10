class c_1703907_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703907_6;
    c_1703907_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0zzz1z1x0x01x1z0110z1xzxx01zzxxzxzxzxzxzxzzzzzxzxxzxzxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
