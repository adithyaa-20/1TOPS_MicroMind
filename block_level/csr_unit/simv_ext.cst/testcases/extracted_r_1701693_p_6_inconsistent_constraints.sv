class c_1701693_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701693_6;
    c_1701693_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx10xx10xz1x1x0z0x01100x01000xxxxzzxzzzzzzxxzzxzzzzzzxxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
