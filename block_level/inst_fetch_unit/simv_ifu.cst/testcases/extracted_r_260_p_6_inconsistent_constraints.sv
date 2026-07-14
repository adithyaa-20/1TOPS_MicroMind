class c_260_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_260_6;
    c_260_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzzz1xz0x0z0x110100z01z0zx010zzxzxxxxzxxxzzzxzxxzzzxxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
