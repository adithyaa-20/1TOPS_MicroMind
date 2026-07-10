class c_1701484_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701484_6;
    c_1701484_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz01xz0x011x1z1110110zz0zz1xx11xzzzzxzxzzzzxzxxxxzzxxzxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
