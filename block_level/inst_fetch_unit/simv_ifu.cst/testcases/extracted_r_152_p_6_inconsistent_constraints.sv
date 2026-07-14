class c_152_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_152_6;
    c_152_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x01x11xxxz1x1xzx110100z1x01z11zzxxzxxzxxxzxxxzzzxzzzzzzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
