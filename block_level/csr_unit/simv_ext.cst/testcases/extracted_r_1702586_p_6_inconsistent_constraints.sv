class c_1702586_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702586_6;
    c_1702586_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zz0x1zzzx0100z0zxxx1xx00101x0zxxzzzxzzzzzzzzxxzxzxzzzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
