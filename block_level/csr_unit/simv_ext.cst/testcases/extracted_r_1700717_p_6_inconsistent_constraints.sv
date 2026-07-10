class c_1700717_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700717_6;
    c_1700717_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x10z1z1zz0z0zz0xx1xxzx11xx110zzzzzzxxxxxzzzzxzxzzxzzxxxxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
