class c_282_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_282_5;
    c_282_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1010xz1z1xzzx11z0zz1011zx1xx0x0zxzxzzxxxzxzxzzzzzzxzxzxzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
