class c_1700964_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700964_6;
    c_1700964_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx11x11111x1z1x0z1xz11z100xzx01zxxxzzxzzxxxzzzzxzzxzzzzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
