class c_1702229_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702229_6;
    c_1702229_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z011xx1x111z100xxx00010111001z1zxxxxzxzxxzxxzzxzxzzxzxxxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
