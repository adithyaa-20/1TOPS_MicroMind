class c_1702642_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702642_6;
    c_1702642_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0001110x0x1xx0110xzxx110x1x1111xxxzzxxzzxzxzxzzzzzxzxxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
