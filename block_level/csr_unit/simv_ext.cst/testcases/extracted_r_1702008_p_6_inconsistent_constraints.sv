class c_1702008_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702008_6;
    c_1702008_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1100xx1x001101zxz0xz001x1x10zxzxxzxzxxxzxzxzzxxxzxxxxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
