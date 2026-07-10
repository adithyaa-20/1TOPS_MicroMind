class c_1702844_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702844_6;
    c_1702844_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx010z1z1zx1xxxz0x1zz0z0z1111zxzxzxxzzzzzzxzzzzzxzzxxxzxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
