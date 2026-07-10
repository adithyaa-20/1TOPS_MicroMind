class c_1702227_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702227_6;
    c_1702227_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzx0x0x1011x11xx00xx0x1x1111zxzzzzzzxxzxzzzxxxxxxzxzzxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
