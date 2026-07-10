class c_1701866_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701866_6;
    c_1701866_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx00xz1101zxz01xz0x0z11xzz1x00xxzxxxxzzxzxzzxxzzzzxzzxzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
