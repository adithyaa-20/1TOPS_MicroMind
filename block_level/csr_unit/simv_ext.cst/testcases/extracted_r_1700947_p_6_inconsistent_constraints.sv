class c_1700947_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700947_6;
    c_1700947_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00111zxx0xz000xxx0xz1z0110x10101zxzzxzxzzzxzzxxzxxxxzzzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
