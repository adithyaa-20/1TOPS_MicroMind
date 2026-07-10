class c_1704949_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704949_6;
    c_1704949_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011z0x0010011xx11x0z01zz0xz0x1xxxzzzzxxxxxxxzxzzxxxzzzxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
