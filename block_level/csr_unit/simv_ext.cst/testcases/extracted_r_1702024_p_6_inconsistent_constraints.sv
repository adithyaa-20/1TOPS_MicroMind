class c_1702024_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702024_6;
    c_1702024_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxx1xx0zxz00xzzx00011x1xxz0zx1xxzzzxzzzzzxzxzzxzxzzzzzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
