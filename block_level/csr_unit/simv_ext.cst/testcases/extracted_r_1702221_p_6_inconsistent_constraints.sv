class c_1702221_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702221_6;
    c_1702221_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxx1zz0x0z0x1z1z110z000xz1zx11zzzxxxzxxzzxzxzzxzxzxxzxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
