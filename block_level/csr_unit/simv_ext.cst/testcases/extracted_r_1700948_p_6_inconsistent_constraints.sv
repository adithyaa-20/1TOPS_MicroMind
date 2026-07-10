class c_1700948_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700948_6;
    c_1700948_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10x111z1110zzx00xzxx01x0xzz110xzzzzzxxzzzzxzzxxzxxzzxzxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
