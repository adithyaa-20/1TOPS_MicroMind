class c_166_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_166_5;
    c_166_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z00xx1zx0x00z0xxzzx010z0x1zxx0xxzzxxxxxxzzzxxzxxxzzzzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
