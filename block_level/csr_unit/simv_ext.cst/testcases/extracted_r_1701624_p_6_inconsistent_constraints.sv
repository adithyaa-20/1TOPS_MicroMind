class c_1701624_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701624_6;
    c_1701624_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz00xzxx0z1z01x1zzz1x00x1x1zx10zxzxxzzzzzzzxzzzxzzzzxzzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
