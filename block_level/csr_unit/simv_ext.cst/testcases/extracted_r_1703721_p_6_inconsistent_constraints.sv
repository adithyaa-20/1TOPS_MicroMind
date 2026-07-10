class c_1703721_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703721_6;
    c_1703721_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0x000x1xz10xz101x0xz10110xz11zxzxzzxxzzzzzxzzxzzzzzxxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
