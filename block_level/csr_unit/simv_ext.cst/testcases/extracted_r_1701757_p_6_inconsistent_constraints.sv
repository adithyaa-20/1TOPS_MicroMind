class c_1701757_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701757_6;
    c_1701757_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00xx1x11z0xxx0x1x0x01xx111z010zzzxzzxzzzzzxzxxxzxxxxzzzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
