class c_1701455_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701455_6;
    c_1701455_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xz0zx00x0zz1z1x0z1011zx1111z01zxzzzzzxxzzxzxxzxxxxzxzxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
