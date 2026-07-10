class c_1701164_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701164_6;
    c_1701164_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx000xzxz1x0zx00zz01x00101xzz000zzxxxzzxzxxxxxzzxzzxxxxzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
