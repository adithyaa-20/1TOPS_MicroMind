class c_1701975_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701975_6;
    c_1701975_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxx1xzz0000101zx1z0x1zzx10zx11zxxxxzzxzzxxxzxxxzxzzzzzzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
