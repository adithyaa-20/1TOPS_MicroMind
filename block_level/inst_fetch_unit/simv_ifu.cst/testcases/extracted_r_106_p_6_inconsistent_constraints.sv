class c_106_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_106_6;
    c_106_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00xx1z01z0x01zxz1x11xxz1xx10x1xxzxxxxxxxxzzzxxzxzxxxxzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
