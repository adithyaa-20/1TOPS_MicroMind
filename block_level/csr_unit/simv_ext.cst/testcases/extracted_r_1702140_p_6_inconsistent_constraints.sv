class c_1702140_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702140_6;
    c_1702140_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx11z0z001z10zx0zz1xzx0xz0z0zx1xzzxzxzxxzxzxzxzzzxxxxzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
