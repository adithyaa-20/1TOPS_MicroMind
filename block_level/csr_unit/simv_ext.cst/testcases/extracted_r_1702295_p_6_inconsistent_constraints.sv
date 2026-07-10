class c_1702295_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702295_6;
    c_1702295_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0zz1z11x0010z0xzzz010110zx1xxxxxzxxzxxzzzxxzxxzzzxxxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
