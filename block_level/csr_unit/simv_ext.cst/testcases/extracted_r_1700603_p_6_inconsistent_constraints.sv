class c_1700603_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700603_6;
    c_1700603_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx0zxzx0zx1z11zzx11z110x110x01xxzzzzzxzzzzxxzxzxzxzzzzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
