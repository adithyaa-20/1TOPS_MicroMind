class c_1702736_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702736_6;
    c_1702736_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01xx10z1x100100111z1z1zxz0xz0z1xxzxzzxzxxzxzzzzzxzxzxxxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
