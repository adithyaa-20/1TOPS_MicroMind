class c_1700795_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700795_6;
    c_1700795_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00zzzz001zxx1xxz11xz1100z0x0010xzzxxxzzzxxxzxzzxzxzzzxzzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
