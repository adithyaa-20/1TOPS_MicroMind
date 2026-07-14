class c_437_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_437_5;
    c_437_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010x1zxxxx0zx1x10101z0x00101x1xzzzzzxxxzxxxxxzxzxxzzzzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
