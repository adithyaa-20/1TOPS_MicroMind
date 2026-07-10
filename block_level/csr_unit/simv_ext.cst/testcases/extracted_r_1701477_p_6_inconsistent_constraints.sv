class c_1701477_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701477_6;
    c_1701477_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xxz1z00x10xz1x0z000100x11x0x0zxzxxxxxxxzzzxzzxzzzzzxxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
