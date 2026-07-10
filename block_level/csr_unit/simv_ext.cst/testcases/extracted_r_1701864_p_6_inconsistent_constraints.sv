class c_1701864_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701864_6;
    c_1701864_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx101zxx11101z0z110zz0xz010zz110zxzzzxzzxxxxxzzzxxzzzzxzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
