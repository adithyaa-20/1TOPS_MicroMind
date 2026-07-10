class c_1700868_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700868_6;
    c_1700868_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxxxzz1zz1z100x0zxxz001z001x00zxxzzzzzxxzzzzzzxxxxzxxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
