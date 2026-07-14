class c_185_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_185_5;
    c_185_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01x0z11z0xz1x11z0z1011zx1001z1zxxzzzzxzzzxxxzzzzxzzzzzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
